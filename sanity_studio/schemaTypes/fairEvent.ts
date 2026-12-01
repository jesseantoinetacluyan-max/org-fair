import {defineField, defineType} from 'sanity'

export const fairEvent = defineType({
  name: 'fairEvent',
  title: 'Fair Event',
  type: 'document',
  fields: [
    defineField({name: 'title', title: 'Title', type: 'string', validation: (rule) => rule.required()}),
    defineField({name: 'orgId', title: 'Org ID', type: 'string', validation: (rule) => rule.required()}),
    defineField({name: 'startsAt', title: 'Starts At', type: 'datetime', validation: (rule) => rule.required()}),
    defineField({name: 'venue', title: 'Venue', type: 'string'}),
    defineField({name: 'description', title: 'Description', type: 'text'}),
    defineField({name: 'cancelled', title: 'Cancelled', type: 'boolean', initialValue: false}),
  ],
  preview: {
    select: {title: 'title', subtitle: 'orgId'},
  },
})
